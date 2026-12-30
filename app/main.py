import logging
import os
from contextlib import asynccontextmanager

import psycopg
from fastapi import FastAPI, HTTPException, Request
from fastapi.responses import JSONResponse
from pydantic import BaseModel, Field

log = logging.getLogger('uvicorn.error')


@asynccontextmanager
async def lifespan(app):
    # Check the database once at startup. Log only the result, never connection details.
    try:
        ensure_schema()
        log.info('Database ready')
    except Exception as exc:
        log.warning('Database not ready: %s', type(exc).__name__)
    yield


app = FastAPI(title='DilaMart API', lifespan=lifespan)

SCHEMA_SQL = '''
CREATE TABLE IF NOT EXISTS products (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    price_usd NUMERIC(10, 2) NOT NULL
);
CREATE TABLE IF NOT EXISTS orders (
    id SERIAL PRIMARY KEY,
    product_id INTEGER NOT NULL REFERENCES products (id),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
'''

SEED_SQL = '''
INSERT INTO products (name, price_usd)
SELECT name, price_usd
FROM (VALUES
    ('Kente scarf', 18.00),
    ('Shea butter jar', 7.50),
    ('Woven basket', 12.00)
) AS sample (name, price_usd)
WHERE NOT EXISTS (SELECT 1 FROM products);
'''

_schema_ready = False


class OrderIn(BaseModel):
    product_id: int
    quantity: int = Field(gt=0, le=100)


def get_connection():
    # A new connection for each request. If the database fails over,
    # the next request connects to the new one.
    return psycopg.connect(
        host=os.environ['DB_HOST'],
        port=os.environ.get('DB_PORT', '5432'),
        dbname=os.environ['DB_NAME'],
        user=os.environ['DB_USER'],
        password=os.environ['DB_PASSWORD'],
        connect_timeout=5,
    )


def ensure_schema():
    global _schema_ready
    if _schema_ready:
        return
    with get_connection() as conn:
        conn.execute('SELECT pg_advisory_xact_lock(42)')  # one starter at a time
        conn.execute(SCHEMA_SQL)
        conn.execute(SEED_SQL)
    _schema_ready = True


@app.exception_handler(psycopg.OperationalError)
async def database_unavailable(request: Request, exc: psycopg.OperationalError):
    return JSONResponse(status_code=503, content={'detail': 'database not reachable'})


@app.get('/health')
def health():
    return {'status': 'ok'}


@app.get('/ready')
def ready():
    try:
        with get_connection() as conn:
            conn.execute('SELECT 1')
    except psycopg.Error:
        raise HTTPException(status_code=503, detail='database not reachable')
    return {'status': 'ready'}


@app.get('/products')
def list_products():
    ensure_schema()
    with get_connection() as conn:
        rows = conn.execute(
            'SELECT id, name, price_usd FROM products ORDER BY id'
        ).fetchall()
    return [{'id': r[0], 'name': r[1], 'price_usd': float(r[2])} for r in rows]


@app.post('/orders', status_code=201)
def create_order(order: OrderIn):
    ensure_schema()
    with get_connection() as conn:
        found = conn.execute(
            'SELECT 1 FROM products WHERE id = %s', (order.product_id,)
        ).fetchone()
        if not found:
            raise HTTPException(status_code=404, detail='product not found')
        row = conn.execute(
            'INSERT INTO orders (product_id, quantity) VALUES (%s, %s) '
            'RETURNING id, created_at',
            (order.product_id, order.quantity),
        ).fetchone()
    return {
        'id': row[0],
        'product_id': order.product_id,
        'quantity': order.quantity,
        'created_at': row[1].isoformat(),
    }


@app.get('/orders')
def list_orders():
    ensure_schema()
    with get_connection() as conn:
        rows = conn.execute(
            'SELECT id, product_id, quantity, created_at '
            'FROM orders ORDER BY id DESC LIMIT 50'
        ).fetchall()
    return [
        {'id': r[0], 'product_id': r[1], 'quantity': r[2], 'created_at': r[3].isoformat()}
        for r in rows
    ]
