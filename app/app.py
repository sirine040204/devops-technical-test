from flask import Flask, jsonify
import os, psycopg2

app = Flask(__name__)

@app.route("/health")
def health():
    return jsonify(status="ok")

@app.route("/visits")
def visits():
    conn = psycopg2.connect(os.environ["DATABASE_URL"])
    cur = conn.cursor()
    cur.execute("CREATE TABLE IF NOT EXISTS visits (id serial PRIMARY KEY)")
    cur.execute("INSERT INTO visits DEFAULT VALUES")
    cur.execute("SELECT count(*) FROM visits")
    n = cur.fetchone()[0]
    conn.commit()
    conn.close()
    return jsonify(visits=n)

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
